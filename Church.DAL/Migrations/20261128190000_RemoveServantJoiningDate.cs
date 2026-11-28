using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;
using Church.DAL.DBcontext;

#nullable disable

namespace Church.DAL.Migrations
{
    /// <summary>
    /// Drops servant joining-date columns and deactivates provisioned Servant.joiningDate
    /// custom field definitions so existing form-data UIs stop showing the field.
    /// Member.JoiningDate is intentionally unchanged.
    /// </summary>
    [DbContext(typeof(ProgramContext))]
    [Migration("20261128190000_RemoveServantJoiningDate")]
    public partial class RemoveServantJoiningDate : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "JoiningDate",
                table: "Servants");

            migrationBuilder.DropColumn(
                name: "JoiningDate",
                table: "AspNetUsers");

            migrationBuilder.Sql(
                """
                UPDATE [CustomFieldDefinitions]
                SET [IsActive] = 0,
                    [IsHidden] = 1
                WHERE [EntityName] = N'Servant'
                  AND [Name] = N'joiningDate';
                """);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<DateOnly>(
                name: "JoiningDate",
                table: "Servants",
                type: "date",
                nullable: true);

            migrationBuilder.AddColumn<DateOnly>(
                name: "JoiningDate",
                table: "AspNetUsers",
                type: "date",
                nullable: true);

            migrationBuilder.Sql(
                """
                UPDATE [CustomFieldDefinitions]
                SET [IsActive] = 1,
                    [IsHidden] = 0
                WHERE [EntityName] = N'Servant'
                  AND [Name] = N'joiningDate';
                """);
        }
    }
}
