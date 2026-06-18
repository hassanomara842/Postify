namespace Postify.Backend.Models
{
    public class AgencyWorkspace
    {
        public int Id { get; set; }
        public string Name { get; set; } = string.Empty;
        
        public ICollection<User> Users { get; set; } = new List<User>();
        public ICollection<OAuthToken> SocialTokens { get; set; } = new List<OAuthToken>();
    }
}
