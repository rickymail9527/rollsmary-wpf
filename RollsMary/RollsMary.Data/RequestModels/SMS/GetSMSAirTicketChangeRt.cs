using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMS {

    [DataContract]
    public class GetSMSAirTicketChangeRt : BaseSMSRt {
        [DataMember]
        public long? pBookingRid { get; set; }
        [DataMember]
        public string pDataLst { get; set; }
        [DataMember]
        public string pGuid { get; set; }
        [DataMember]
        public string pLangCd { get; set; }

    }
}