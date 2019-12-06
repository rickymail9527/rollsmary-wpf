
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetKPITeamTargetLstRt : BaseListRt {
        [DataMember]
        public long pDeptRID { get; set; }

        [DataMember]
        public string pYearMth { get; set; }


    }
}
