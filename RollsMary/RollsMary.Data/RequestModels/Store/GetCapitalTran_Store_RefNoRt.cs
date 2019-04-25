using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {

    [DataContract]
    public class GetCapitalTran_Store_RefNoRt : BaseListRt {
        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pTranType { get; set; }
    }
}