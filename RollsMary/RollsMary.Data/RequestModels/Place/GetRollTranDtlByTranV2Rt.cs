using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]

    public class GetRollTranDtlByTranV2Rt : BaseRt {
        [DataMember]
        public string pTranNo { get; set; }

    }
}
