using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Postify.Backend.Data;
using Postify.Backend.Models;
using System.Security.Claims;

namespace Postify.Backend.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [Authorize] // Requires JWT Authentication
    public class SocialMediaController : ControllerBase
    {
        private readonly AppDbContext _context;

        public SocialMediaController(AppDbContext context)
        {
            _context = context;
        }

        // 1. Get linked accounts for the current workspace
        [HttpGet("accounts")]
        public async Task<IActionResult> GetLinkedAccounts()
        {
            var workspaceIdClaim = User.FindFirst("WorkspaceId")?.Value;
            if (workspaceIdClaim == null) return Unauthorized();

            var workspaceId = int.Parse(workspaceIdClaim);
            
            var tokens = await _context.OAuthTokens
                .Where(t => t.WorkspaceId == workspaceId)
                .Select(t => new { t.Id, t.Platform, t.ExpiresAt })
                .ToListAsync();

            return Ok(tokens);
        }

        // 2. Generate OAuth Login URLs (Stubs for now until actual Client IDs are provided)
        [HttpGet("connect/{platform}")]
        public IActionResult Connect(string platform)
        {
            var workspaceIdClaim = User.FindFirst("WorkspaceId")?.Value;
            if (workspaceIdClaim == null) return Unauthorized();

            // We pass the workspaceId in the 'state' parameter so we know which workspace to save the token to when the callback hits.
            var state = workspaceIdClaim; 
            var redirectUri = $"https://localhost:5001/api/socialmedia/callback/{platform}";
            
            var authUrl = platform.ToLower() switch
            {
                "facebook" => $"https://www.facebook.com/v19.0/dialog/oauth?client_id=YOUR_APP_ID&redirect_uri={redirectUri}&state={state}&scope=pages_manage_posts,pages_read_engagement",
                "linkedin" => $"https://www.linkedin.com/oauth/v2/authorization?response_type=code&client_id=YOUR_CLIENT_ID&redirect_uri={redirectUri}&state={state}&scope=w_member_social",
                "x" => $"https://twitter.com/i/oauth2/authorize?response_type=code&client_id=YOUR_CLIENT_ID&redirect_uri={redirectUri}&state={state}&scope=tweet.read%20tweet.write%20users.read",
                _ => null
            };

            if (authUrl == null) return BadRequest(new { Message = "Unsupported platform." });

            return Ok(new { Url = authUrl });
        }

        // 3. Callback to receive the code and save token (Stubbed token exchange)
        [HttpGet("callback/{platform}")]
        [AllowAnonymous] // This is hit by the browser redirect from the social platform, so no JWT is present.
        public async Task<IActionResult> Callback(string platform, [FromQuery] string code, [FromQuery] string state)
        {
            // The 'state' parameter contains our WorkspaceId
            if (string.IsNullOrEmpty(state) || !int.TryParse(state, out int workspaceId))
            {
                return BadRequest("Invalid state parameter.");
            }

            // In a real scenario, you exchange the 'code' for an 'access_token' via HTTP POST to the platform's API using your Client Secret.
            // For now, we simulate a successful exchange:
            var mockAccessToken = $"mock_access_token_for_{platform}_{Guid.NewGuid()}";
            
            var token = new OAuthToken
            {
                Platform = platform,
                AccessToken = mockAccessToken,
                ExpiresAt = DateTime.UtcNow.AddDays(60), // Typical long-lived token length
                WorkspaceId = workspaceId
            };

            _context.OAuthTokens.Add(token);
            await _context.SaveChangesAsync();

            // Redirect back to the frontend app (e.g., deep link for mobile or web route)
            return Redirect($"http://localhost:3000/social-accounts?status=success&platform={platform}");
        }
    }
}
