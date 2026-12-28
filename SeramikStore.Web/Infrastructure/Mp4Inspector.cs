#nullable enable
using System.Buffers.Binary;
using System.Text;

namespace SeramikStore.Web.Infrastructure
{
    /// <summary>MP4 dosyasının başlığından okunan bilgiler.</summary>
    public record Mp4Info(double DurationSeconds, string VideoCodec)
    {
        /// <summary>Bütün tarayıcılarda oynayan format (H.264).</summary>
        public bool IsH264 => VideoCodec is "avc1" or "avc3";
    }

    /// <summary>
    /// MP4 başlığını (ftyp + moov) okur. Dosya adına ya da tarayıcının bildirdiği türe güvenilmez;
    /// iPhone'un HEVC videoları da .mp4 uzantılı olabildiği için codec dosyanın içinden okunur.
    /// </summary>
    public static class Mp4Inspector
    {
        private const int MaxMoovBytes = 8 * 1024 * 1024;

        /// <summary>Geçerli bir MP4 değilse ya da video izi yoksa null döner.</summary>
        public static Mp4Info? Read(Stream stream)
        {
            var header = new byte[16];
            long position = 0;
            var isFirst = true;

            while (position + 8 <= stream.Length)
            {
                stream.Position = position;
                stream.ReadExactly(header, 0, 8);
                long size = BinaryPrimitives.ReadUInt32BigEndian(header);
                var type = Encoding.ASCII.GetString(header, 4, 4);
                var headerSize = 8;

                if (size == 1) // 64 bit boyut
                {
                    if (position + 16 > stream.Length)
                        return null;
                    stream.ReadExactly(header, 8, 8);
                    size = BinaryPrimitives.ReadInt64BigEndian(header.AsSpan(8));
                    headerSize = 16;
                }
                else if (size == 0) // dosyanın sonuna kadar
                {
                    size = stream.Length - position;
                }

                if (size < headerSize || size > stream.Length - position)
                    return null;
                if (isFirst && type != "ftyp")
                    return null;
                isFirst = false;

                if (type == "moov")
                {
                    if (size > MaxMoovBytes)
                        return null;
                    var moov = new byte[size - headerSize];
                    stream.ReadExactly(moov);
                    return ReadMoov(moov);
                }

                position += size;
            }

            return null;
        }

        private static Mp4Info? ReadMoov(byte[] moov)
        {
            double duration = 0;
            string? codec = null;

            foreach (var (type, body) in Boxes(moov))
            {
                if (type == "mvhd")
                    duration = ReadDuration(body.Span);
                else if (type == "trak")
                    codec ??= ReadVideoCodec(body);
            }

            return codec == null || duration <= 0 ? null : new Mp4Info(duration, codec);
        }

        private static double ReadDuration(ReadOnlySpan<byte> mvhd)
        {
            if (mvhd.Length < 20)
                return 0;

            uint timescale;
            double duration;
            if (mvhd[0] == 1)
            {
                if (mvhd.Length < 32)
                    return 0;
                timescale = BinaryPrimitives.ReadUInt32BigEndian(mvhd[20..]);
                duration = BinaryPrimitives.ReadUInt64BigEndian(mvhd[24..]);
            }
            else
            {
                timescale = BinaryPrimitives.ReadUInt32BigEndian(mvhd[12..]);
                duration = BinaryPrimitives.ReadUInt32BigEndian(mvhd[16..]);
            }

            return timescale == 0 ? 0 : duration / timescale;
        }

        /// <summary>İz video ise codec'i (stsd'deki ilk kaydın türü), değilse null.</summary>
        private static string? ReadVideoCodec(ReadOnlyMemory<byte> trak)
        {
            var mdia = Find(trak, "mdia");
            var hdlr = Find(mdia, "hdlr");
            if (hdlr.Length < 12 || Encoding.ASCII.GetString(hdlr.Span.Slice(8, 4)) != "vide")
                return null;

            var stsd = Find(Find(Find(mdia, "minf"), "stbl"), "stsd");
            return stsd.Length < 16 ? null : Encoding.ASCII.GetString(stsd.Span.Slice(12, 4));
        }

        private static ReadOnlyMemory<byte> Find(ReadOnlyMemory<byte> parent, string type)
        {
            foreach (var box in Boxes(parent))
                if (box.Type == type)
                    return box.Body;
            return ReadOnlyMemory<byte>.Empty;
        }

        private static IEnumerable<(string Type, ReadOnlyMemory<byte> Body)> Boxes(ReadOnlyMemory<byte> data)
        {
            while (data.Length >= 8)
            {
                var size = BinaryPrimitives.ReadUInt32BigEndian(data.Span);
                if (size < 8 || size > data.Length)
                    yield break;

                yield return (Encoding.ASCII.GetString(data.Span.Slice(4, 4)), data[8..(int)size]);
                data = data[(int)size..];
            }
        }
    }
}
