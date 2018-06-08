using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetCompanyRt : BaseListRt {

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public string pCName { get; set; }
    }
}