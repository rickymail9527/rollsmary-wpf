using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.OperateContext {

    public partial class GetOperateSMSResult {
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