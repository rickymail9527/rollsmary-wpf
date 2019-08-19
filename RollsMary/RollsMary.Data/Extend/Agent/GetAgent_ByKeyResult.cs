using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.AgentContext {
    public partial class GetAgent_ByKeyResult {
        private string _wCityDesc = "";
        private string _wCountyDesc = "";
        private bool _wIsEnabled = false;

        [DataMember]
        public string wCityDesc {
            get { return _wCityDesc; }
            set { _wCityDesc = value; }
        }
        [DataMember]
        public string wCountyDesc {
            get { return _wCountyDesc; }
            set { _wCountyDesc = value; }
        }
        
    }
}
