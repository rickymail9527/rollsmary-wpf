using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.Web.Models {
    public class clsTableGroupByCompRoom {
        public int wCompNo { get; set; }
        public string wCompCName { get; set; }
        public string wCity { get; set; }
        public int wTotalRoom { get; set; }
        public int wTotalTable { get; set; }
        public int wIdleRoom { get; set; }
        public int wIdleTable { get; set; }
    }
}