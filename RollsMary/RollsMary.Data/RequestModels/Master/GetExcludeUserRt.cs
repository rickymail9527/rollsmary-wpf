using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetExcludeUserRt : BaseListRt {

        [DataMember]
        public string pExcludeUserRID { get; set; }

    }
}
