using System;
using System.Web.UI;

namespace Student_Information_Management_System
{
    public partial class SiteMaster : MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Theme"] == null)
            {
                Session["Theme"] = "Light";
            }

            string theme = Session["Theme"].ToString();

            if (theme == "Dark")
            {
                Page.Header.Attributes["data-theme"] = "dark";
            }
            else
            {
                Page.Header.Attributes["data-theme"] = "light";
            }
        }
    }
}