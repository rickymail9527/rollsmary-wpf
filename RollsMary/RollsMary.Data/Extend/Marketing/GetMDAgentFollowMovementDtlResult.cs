using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.MarketingContext {
    public partial class GetMDAgentFollowMovementDtlResult {

        //private string _wActionCode = "";

        //[DataMember]
        //public string wActionCode {
        //    get { return _wActionCode; }
        //    set { _wActionCode = value; }
        //}

        //private string _wActionDesc = "";

        //[DataMember]
        //public string wActionDesc {
        //    get { return _wActionDesc; }
        //    set { _wActionDesc = value; }
        //}

        //private string _wActionRemark = "";

        //[DataMember]
        //public string wActionRemark {
        //    get { return _wActionRemark; }
        //    set { _wActionRemark = value; }
        //}

        private string _wImportTeamName = "";

        [DataMember]
        public string wImportTeamName {
            get { return _wImportTeamName; }
            set { _wImportTeamName = value; }
        }

        private string _wImportUsrId = "";

        [DataMember]
        public string wImportUsrId {
            get { return _wImportUsrId; }
            set { _wImportUsrId = value; }
        }

        //private string _wType = "";

        //[DataMember]
        //public string wType {
        //    get { return _wType; }
        //    set { _wType = value; }
        //}
    }
}
