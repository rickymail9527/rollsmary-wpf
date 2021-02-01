using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetUserDeptRt : BaseListRt {

        [DataMember]
        public long pUserRID { get; set; }

        [DataMember]
        public string pUsrId { get; set; }

    }
}
