using System.Collections.Generic;

namespace RollsMary.Operate.Model {
    public class MenuItemLocation {
        public string ParentCode { get; set; }
        public string ParentTitle { get; set; }
        public string Code { get; set; }
        public string Title { get; set; }
        public List<MenuItemLocation> Children { get; set; }

    }
}
