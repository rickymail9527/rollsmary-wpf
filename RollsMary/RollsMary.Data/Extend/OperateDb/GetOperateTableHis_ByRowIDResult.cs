using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.OperateDbContext {
    public partial class GetOperateTableHis_ByRowIDResult {
        private string _RecordState;

        [DataMember]
        public string RecordState {
            get { return _RecordState; }
            set { _RecordState = value; }
        }
    }
}
