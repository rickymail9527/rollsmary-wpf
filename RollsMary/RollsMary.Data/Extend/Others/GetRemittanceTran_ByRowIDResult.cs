using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.OthersContext {

    public partial class GetRemittanceTran_ByRowIDResult {

        [DataMember]
        public bool wCanExchagne {
            get { return wExchangeStatus == 'N' && wIsVoid == 'Y'; }
            set { }
        }

        [DataMember]
        public bool wCanVoid {
            get { return wExchangeStatus == 'Y' && wIsVoid == 'Y' && string.IsNullOrEmpty(wGuid); }
            set { }
        }


    }
}