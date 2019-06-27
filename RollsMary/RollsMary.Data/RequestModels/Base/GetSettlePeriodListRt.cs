using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetSettlePeriodListRt : BaseRt {

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pShowType { get; set; }
    }
}