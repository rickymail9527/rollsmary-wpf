using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetPeriodCodeInRt : BaseListRt {

        [DataMember]
        public int? pMainCompNo { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pFromCRM { get; set; }

        [DataMember]
        public DateTime? pInputDate { get; set; }

        [DataMember]
        public DateTime? pInputTime { get; set; }
    }
}