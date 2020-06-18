using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetLookUpItemListByTypesRt {
        [DataMember]
        public string pRecTypes { get; set; }
    }
}