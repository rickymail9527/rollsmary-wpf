using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetExcludeUserRt : BaseListRt {

        [DataMember]
        public long pExcludeUserRID { get; set; }

        [DataMember]
        public string pUsrId { get; set; }

    }
}
