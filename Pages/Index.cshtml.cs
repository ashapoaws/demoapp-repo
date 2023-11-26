using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Amazon.Util;
using System.Net.Http.Headers;
using System.Text.Json;

namespace onepageapp.Pages;

public class IndexModel : PageModel
{
    private readonly ILogger<IndexModel> _logger;

    public IndexModel(ILogger<IndexModel> logger)
    {
        _logger = logger;
    }

    public string InstanceId { get; private set; } = "fargate";
    public string AzName { get; private set; } = "unknown";
    public string TaskName { get; set; } = "unknown";

    public async Task<Metadata> GetFargateMetadata()
    {
        using HttpClient client = new();
        client.DefaultRequestHeaders.Accept.Clear();
        client.DefaultRequestHeaders.Accept.Add(
            new MediaTypeWithQualityHeaderValue("application/json"));
        client.DefaultRequestHeaders.Add("User-Agent", ".NET Foundation Repository Reporter");

        Metadata metadata = await ProcessRepositoriesAsync(client);
        return metadata ?? new();

        static async Task<Metadata> ProcessRepositoriesAsync(HttpClient client)
        {
            var uri = Environment.GetEnvironmentVariable("ECS_CONTAINER_METADATA_URI_V4") + "/task";
            var json = await client.GetStringAsync(uri);
            Metadata? metadata = JsonSerializer.Deserialize<Metadata>(json);
            return metadata ?? new();
        }
    }

    public async Task OnGet()
    {
        if (EC2InstanceMetadata.InstanceId != null) 
            InstanceId = EC2InstanceMetadata.InstanceId;
        if (EC2InstanceMetadata.AvailabilityZone != null)
            AzName = EC2InstanceMetadata.AvailabilityZone;
        Metadata meta = await GetFargateMetadata();
        if (meta?.AvailabilityZone != null)
            AzName = meta.AvailabilityZone;
        if (meta?.TaskARN != null)
        {
            int index = meta?.TaskARN.IndexOf("/") ?? default(int);
            if (index >= 0)
                TaskName = meta?.TaskARN.Substring(index) ?? "too long";
        }
    }
}
