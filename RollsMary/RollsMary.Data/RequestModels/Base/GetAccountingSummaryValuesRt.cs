using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class GetAccountingSummaryValuesRt : BaseRt {
        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public DateTime? pCutOffDate { get; set; }
    }
}
