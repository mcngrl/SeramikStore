using Azure;
using FirebaseAdmin.Messaging;
using Microsoft.AspNetCore.Http;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Hosting;
using Newtonsoft.Json.Linq;
using SeramikStore.Services;
using SeramikStore.Services.Infrastructure;
using System.Data;
using static Google.Apis.Requests.BatchRequest;

public class NotificationService : INotificationService
{
    private readonly string _connectionString;
    private readonly IAppLogService _appLogService;
    private readonly IHostEnvironment _environment;

    public NotificationService(IConfiguration configuration, IAppLogService appLogService, IHostEnvironment environment)
    {
        _connectionString = configuration.GetConnectionString("DefaultConnection");
        _appLogService = appLogService;
        _environment = environment;
    }
    public async Task SendToAdmin(string title, string body)
    {
        title = $"{_environment.SystemTag()} {title}";

        var logDir = Path.Combine(Directory.GetCurrentDirectory(), "logs");
        Directory.CreateDirectory(logDir); // logs klasörü yoksa oluştur

        var tokens = new List<string>();
        using (SqlConnection con = new(_connectionString))
        using (SqlCommand cmd = new("sp_AdminFcmToken_GetAll", con))
        {
            cmd.CommandType = CommandType.StoredProcedure;
            con.Open();
            using (var reader = cmd.ExecuteReader())
            {
                while (reader.Read())
                    tokens.Add(reader["Token"].ToString()!);
            }
        }
        await _appLogService.SuccessAsync("Notification", "SendToAdmin", $"SendToAdmin çalıştı. title:{title} body:{body}");

        foreach (var token in tokens)
        {
            var message = new Message()
            {
                Token = token,
                Notification = new Notification
                {
                    Title = title,
                    Body = body
                },
                Android = new AndroidConfig
                {
                    Priority = Priority.High
                },
                Apns = new ApnsConfig
                {
                    Aps = new Aps { Sound = "default" }
                }
            };



            try
            {
                if (FirebaseMessaging.DefaultInstance!=null)
                {
                    var response = await FirebaseMessaging.DefaultInstance.SendAsync(message);

                    await _appLogService.SuccessAsync("Notification", "SendToAdmin",
                    $"Bildirim gönderildi. Token: {token.Substring(0, 20)}.{response.ToString()}");
                }
                else                {
                    await _appLogService.ErrorAsync("Notification", "SendToAdmin",
                    $"FirebaseMessaging.DefaultInstance null. Bildirim gönderilemedi. Token: {token.Substring(0, 20)}");
                }

            }
            catch (Exception ex)
            {
                await _appLogService.ErrorAsync("Notification", "SendToAdmin",
                    $"Bildirim gönderilemedi. Token: {token.Substring(0, 20)}",ex);

                if (ex.Message.Contains("unregistered") || ex.Message.Contains("invalid-registration-token"))
                {
                    using SqlConnection con = new(_connectionString);
                    using SqlCommand cmd = new("sp_AdminFcmToken_Delete", con);
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@Token", token);
                    con.Open();
                    cmd.ExecuteNonQuery();
                }
            }
        }
    }
}