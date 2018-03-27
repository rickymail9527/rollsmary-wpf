using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetAllotmentsofFerryRecordRt : BaseListRt {
        [DataMember]
        public long? pRouteRid { get; set; }

        [DataMember]
        public string pTicketType { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public bool pIsVisibleCnt { get; set; }

        [DataMember]
        public List<MultipleSelection<long>> pCounterRidXML { get; set; }

        [DataMember]
        public string pTicketNo { get; set; }

        [DataMember]
        public string pInitialsTkt { get; set; }

        [DataMember]
        public string pSort { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }

}
