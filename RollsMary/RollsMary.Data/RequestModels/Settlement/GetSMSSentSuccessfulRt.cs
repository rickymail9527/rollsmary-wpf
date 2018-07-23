using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetSMSSentSuccessfulRt : BaseRt {

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public long? pReferRid { get; set; }
    }
}