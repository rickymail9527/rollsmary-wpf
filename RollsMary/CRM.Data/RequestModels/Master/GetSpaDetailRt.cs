using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetSpaDetailRt : BaseListRt {
        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public List<MultipleSelection<long>> pHotelRidXML { get; set; }

        [DataMember]
        public string pwLangcd { get; set; }

        [DataMember]
        public char? pwStatus { get; set; }

    }
}
