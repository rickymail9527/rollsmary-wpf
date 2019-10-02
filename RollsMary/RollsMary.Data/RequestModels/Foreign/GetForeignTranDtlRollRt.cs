using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Foreign {

    [DataContract]
    public class GetForeignTranDtlRollRt : BaseListRt {

        [DataMember]
        public long pForeignTranDtlRID { get; set; }

        [DataMember]
        public string pForeignTourNo { get; set; }
    }
}