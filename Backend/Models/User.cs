namespace Postify.Backend.Models
{
    public class User
    {
        public int Id { get; set; }
        public string FullName { get; set; } = string.Empty;
        public string Email { get; set; } = string.Empty;
        public string PasswordHash { get; set; } = string.Empty;
        
        public int WorkspaceId { get; set; }
        public AgencyWorkspace Workspace { get; set; } = null!;
    }
}
