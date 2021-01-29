using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetUserDeptRt : BaseListRt {

        [DataMember]
        public string pUsrRID { get; set; }

    }
}
