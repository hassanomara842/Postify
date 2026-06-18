using System;

namespace Postify.Backend.Models
{
    public class OAuthToken
    {
        public int Id { get; set; }
        public string Platform { get; set; } = string.Empty; // Facebook, Instagram, LinkedIn, X
        public string AccessToken { get; set; } = string.Empty;
        public string? RefreshToken { get; set; }
        public DateTime ExpiresAt { get; set; }
        
        public int WorkspaceId { get; set; }
        public AgencyWorkspace Workspace { get; set; } = null!;
    }
}
