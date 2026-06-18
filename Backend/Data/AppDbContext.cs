using Microsoft.EntityFrameworkCore;
using Postify.Backend.Models;

namespace Postify.Backend.Data
{
    public class AppDbContext : DbContext
    {
        public AppDbContext(DbContextOptions<AppDbContext> options) : base(options) { }

        public DbSet<User> Users { get; set; }
        public DbSet<AgencyWorkspace> Workspaces { get; set; }
        public DbSet<OAuthToken> OAuthTokens { get; set; }

        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            base.OnModelCreating(modelBuilder);
            
            // Relationships
            modelBuilder.Entity<User>()
                .HasOne(u => u.Workspace)
                .WithMany(w => w.Users)
                .HasForeignKey(u => u.WorkspaceId);

            modelBuilder.Entity<OAuthToken>()
                .HasOne(t => t.Workspace)
                .WithMany(w => w.SocialTokens)
                .HasForeignKey(t => t.WorkspaceId);
        }
    }
}
