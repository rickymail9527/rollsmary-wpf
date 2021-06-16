using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class OPAPI_SetCustImageRt : BaseRt {
        [DataMember]
        public string RefNo { get; set; }
        [DataMember]
        public string CustNo { get; set; }
        [DataMember]
        public byte[] ImageBytes { get; set; }


    }
}
