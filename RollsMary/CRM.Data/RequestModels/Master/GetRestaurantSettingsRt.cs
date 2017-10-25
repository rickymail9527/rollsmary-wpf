using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetRestaurantSettingsRt : BaseListRt {

        [DataMember]
        public string pRegion { get; set; }

        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public List<MultipleSelection<long>> pHotelRidXML { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
