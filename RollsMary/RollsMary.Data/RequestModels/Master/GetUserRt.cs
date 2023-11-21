using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetUserRt : BaseListRt {

        [DataMember]
        public string pUsrID { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}