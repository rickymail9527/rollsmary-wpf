using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetEliUoCustomerIOUListRt : BaseListRt {

        [DataMember]
        public string pEliteCodeIn { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public DateTime? pDate { get; set; }
    }
}