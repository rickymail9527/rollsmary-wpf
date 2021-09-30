using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetDepartmentLstRt : BaseListRt {

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pCName { get; set; }

        [DataMember]
        public string pCode { get; set; }
    }
}