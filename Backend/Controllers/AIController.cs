using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Text;
using System.Text.Json;

namespace Postify.Backend.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [Authorize] // Requires JWT Authentication
    public class AIController : ControllerBase
    {
        private readonly IHttpClientFactory _httpClientFactory;

        public AIController(IHttpClientFactory httpClientFactory)
        {
            _httpClientFactory = httpClientFactory;
        }

        [HttpPost("generate")]
        [AllowAnonymous] // TEMPORARY: Allow testing without full Login UI in Flutter
        public async Task<IActionResult> GeneratePost([FromBody] GeneratePostRequest dto)
        {
            // Create a client to talk to our Python AI Microservice
            var client = _httpClientFactory.CreateClient();
            // In production, this URL should be in appsettings.json
            var pythonServiceUrl = "http://localhost:8000/generate"; 
            
            var options = new JsonSerializerOptions { PropertyNamingPolicy = JsonNamingPolicy.CamelCase };
            var content = new StringContent(JsonSerializer.Serialize(dto, options), Encoding.UTF8, "application/json");
            
            try
            {
                var response = await client.PostAsync(pythonServiceUrl, content);
                
                if (response.IsSuccessStatusCode)
                {
                    var responseString = await response.Content.ReadAsStringAsync();
                    return Ok(JsonSerializer.Deserialize<object>(responseString, new JsonSerializerOptions { PropertyNameCaseInsensitive = true }));
                }
                
                var errorString = await response.Content.ReadAsStringAsync();
                return StatusCode((int)response.StatusCode, $"Error from AI Microservice: {errorString}");
            }
            catch (Exception ex)
            {
                return StatusCode(500, $"Internal server error while connecting to AI Service: {ex.Message}");
            }
        }
    }

    public class GeneratePostRequest
    {
        public string Topic { get; set; }
        public string Tone { get; set; } = "professional";
        public string Dialect { get; set; } = "Modern Standard Arabic";
        public string Platform { get; set; } = "Facebook";
    }
}
