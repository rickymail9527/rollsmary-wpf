using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.SettlementContext {
    public partial class SCM_GetTelebetTranInfo_EasyBetResult {

        private string _ZoneCD = "";
        [DataMember]
        public string wZoneCD {
            get { return _ZoneCD ?? ""; }
            set { _ZoneCD = value; }
        }
    }
}
