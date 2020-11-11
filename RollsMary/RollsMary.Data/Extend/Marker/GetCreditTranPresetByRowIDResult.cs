using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.MarkerContext {
    public partial class GetCreditTranPresetByRowIDResult {
        private long _wCreditAppRid = 0;

        [DataMember]
        public long wCreditAppRid {
            get { return _wCreditAppRid; }
            set { _wCreditAppRid = value; }
        }

        private string _wCreditAppDeptRemark;
        [DataMember]
        public string wCreditAppDeptRemark {
            get { return _wCreditAppDeptRemark; }
            set { _wCreditAppDeptRemark = value; }
        }
    }
}
