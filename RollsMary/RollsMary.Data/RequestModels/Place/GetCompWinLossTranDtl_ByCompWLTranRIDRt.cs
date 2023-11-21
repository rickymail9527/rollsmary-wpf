using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class GetCompWinLossTranDtl_ByCompWLTranRIDRt : BaseListRt {
        [DataMember]
        public long pCompWLTranRowID { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public DateTime pDate { get; set; }

        [DataMember]
        public char pSpecialRole { get; set; }

        [DataMember]
        public char pIsTemplate { get; set; }
    }
}
