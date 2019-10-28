using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetCapitalTranFreezeDtl_Amount_ByRefNoIOUTypeRt : BaseRt {

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pIOUType { get; set; }
    }
}