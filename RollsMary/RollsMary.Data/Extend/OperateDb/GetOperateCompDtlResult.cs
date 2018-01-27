using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.OperateDbContext {
    public partial class GetOperateCompDtlResult {
        private string _wAgentCode_Display;
        [DataMember]
        public string wAgentCode_Display {
            get { return _wAgentCode_Display; }
            set { _wAgentCode_Display = value; }
        }

        private string _wUpdCName;
        [DataMember]
        public string wUpdCName {
            get { return _wUpdCName; }
            set { _wUpdCName = value; }
        }
    }
}
