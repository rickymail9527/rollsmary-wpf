using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.OthersContext {

    public partial class GetIOUWarnSMSResult {
        private bool _wCanSelect = true;

        [DataMember]
        public bool wCanSelect {
            get { return (wNeedNotSend??'N') == 'N' && (wStatus??'O') == 'O'; }
            set { _wCanSelect = value; }
        }

        private long _wUpdBy;

        [DataMember]
        public long wUpdBy {
            get { return _wUpdBy; }
            set { _wUpdBy = value; }
        }

        private DateTime _wUpdDt;

        [DataMember]
        public DateTime wUpdDt {
            get { return _wUpdDt; }
            set { _wUpdDt = value; }
        }
    }
}