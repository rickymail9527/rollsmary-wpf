using RollsMary.Base.Model.Messages;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Marker.Model.Messages {
    public class PrintPreviewSpecialMarkerMessage : PrintMessageBase {
        public string wRefNo { get; set; }
        public string wAgentStaff { get; set; }
        public DateTime wCurDateTime { get; set; }
        public string wRemark { get; set; }
        public string wBorrower { get; set; }
        public string wIDNo { get; set; }
        public decimal? wAmount { get; set; }
        public string wAgentCodeIn { get; set; }
    }
}
