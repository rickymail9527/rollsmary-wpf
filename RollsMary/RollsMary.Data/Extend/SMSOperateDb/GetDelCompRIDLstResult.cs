using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.SMSOperateDbContext {
    public partial class GetDelCompRIDLstResult {
        private long _wDelOperateCompRID;
        public long wDelOperateCompRID {
            get { return _wDelOperateCompRID; }
            set { _wDelOperateCompRID = value; }
        }
    }
}
