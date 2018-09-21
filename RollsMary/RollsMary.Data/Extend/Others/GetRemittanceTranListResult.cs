using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.OthersContext {

    public partial class GetRemittanceTranListResult {

        [DataMember]
        public bool wCanExchange {
            get { return wExchangeStatus == 'N' && wIsVoid == 'N'; }
            set { }
        }

        [DataMember]
        public bool wCanVoid {
            get { return wExchangeStatus == 'Y' && wIsVoid == 'N' && !string.IsNullOrEmpty(wGuid); }
            set { }
        }


    }
}