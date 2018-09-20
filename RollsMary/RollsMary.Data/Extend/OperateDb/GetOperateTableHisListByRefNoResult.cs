using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.OperateDbContext {
    public partial class GetOperateTableHisListByRefNoResult {
        private string _wUpdCName { get; set; }
        [DataMember]
        public string wUpdCName {
            get { return _wUpdCName; }
            set { _wUpdCName = value; }
        }
    }
}