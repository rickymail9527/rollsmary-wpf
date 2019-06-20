using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetCashTransferLstRt : BaseListRt {
        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pInAgentCodeIn { get; set; }

        [DataMember]
        public string pCashTransferStatus { get; set; }

        [DataMember]
        public DateTime? pTranDt { get; set; }

        [DataMember]
        public string pTranDate { get; set; }

        [DataMember]
        public List<MultipleSelection<long>> pCounterRidXML { get; set; }
    }
}
