using System;

namespace RollsMary.Share.Models {
    public class MDContactNotesModel : ModelBase {

        public long RowID { get; set; }
        public string pAgentCodeIn { get; set; }
        public string pLineGrp { get; set; }
        public string pLocationGrp { get; set; }
        public char pStatus { get; set; }
        public DateTime wStartDateTime { get; set; }
        public DateTime wEndDateTime { get; set; }
        public string wTripTitle { get; set; }
        public string wRemark { get; set; }
    }
}
