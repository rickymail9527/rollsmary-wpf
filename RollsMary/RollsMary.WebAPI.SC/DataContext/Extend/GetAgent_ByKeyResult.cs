using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SC.DataContext.ApiSCDataContext {
    public partial class GetAgent_ByKeyResult {
        private string _wFromPage = "SC_SET_AGENT_AUTH";

        [DataMember]
        public string wFromPage {
            get {
                return _wFromPage ?? "SC_SET_AGENT_AUTH";
            }
            set {
                _wFromPage = value;
            }
        }
    }
}