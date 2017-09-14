using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SCM.DataContext {
    public partial class SCM_GetTelebetTranCheckOutResult {

        private string _ZoneCD = "";
        [DataMember]
        public string wZoneCD {
            get { return _ZoneCD ?? ""; }
            set { _ZoneCD = value; }
        }
        private decimal _wAgentTotCustCurTableBal;
        [DataMember]
        public decimal wAgentTotCustCurTableBal {
            get { return _wAgentTotCustCurTableBal; }
            set { _wAgentTotCustCurTableBal = value; }
        }
    }
}