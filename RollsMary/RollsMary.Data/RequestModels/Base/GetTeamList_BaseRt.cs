using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetTeamList_BaseRt : BaseRt {

        [DataMember]
        public string pTeamName { get; set; }

        [DataMember]
        public long pDeptRID { get; set; }

        [DataMember]
        public string pDeptCode { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pStatus { get; set; }


    }
}