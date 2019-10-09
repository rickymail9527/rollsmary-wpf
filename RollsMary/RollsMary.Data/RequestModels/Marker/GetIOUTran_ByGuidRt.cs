using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetIOUTran_ByGuidRt : BaseRt {
        
        [DataMember]
        public string pGuid { get; set; }
    }
}