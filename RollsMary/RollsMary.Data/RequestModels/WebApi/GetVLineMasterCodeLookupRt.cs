using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetVLineMasterCodeLookupRt : BaseListRt {

        [DataMember]
        public string pType { get; set; }
    }
}