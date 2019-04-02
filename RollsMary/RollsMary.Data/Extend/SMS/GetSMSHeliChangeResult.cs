using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext {

    public partial class GetSMSHeliChangeResult {        
        private string _wRoute;
        private string _wQuantityStr;        
        
        [DataMember]
        public string wRoute {
            get {
                return _wRoute;
            }
            set {
                _wRoute = value;
            }
        }

        [DataMember]
        public string wQuantityStr {
            get {
                return _wQuantityStr;
            }
            set {
                _wQuantityStr = value;
            }
        }

    }
}