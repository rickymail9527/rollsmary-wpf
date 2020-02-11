using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetUsrRt : BaseListRt {

        [DataMember]
        public string pUsrId { get; set; }

        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public string pRoleCd { get; set; }

        [DataMember]
        public string pDept { get; set; }
    }
}