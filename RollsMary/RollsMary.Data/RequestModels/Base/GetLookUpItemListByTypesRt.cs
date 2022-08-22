using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetLookUpItemListByTypesRt {
        [DataMember]
        public string pRecTypes { get; set; }
    }
}