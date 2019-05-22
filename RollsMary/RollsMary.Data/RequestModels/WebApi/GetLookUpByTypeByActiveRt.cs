using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetLookUpByTypeByActiveRt : BaseListRt {

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pCode { get; set; }
    }
}