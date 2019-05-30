using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {

    [DataContract]
    public class GetShiftHandoverRt : BaseListRt {

        [DataMember]
        public DateTime? pFromShiftDt { get; set; }

        [DataMember]
        public DateTime? pToShiftDt { get; set; }

        [DataMember]
        public string pDepartment { get; set; }

        [DataMember]
        public long? pShiftRid { get; set; }

        [DataMember]
        public List<MultipleSelection<long>> pCounterRidXML { get; set; }

        [DataMember]
        public List<MultipleSelection<string>> pStatusXML { get; set; }

        [DataMember]
        public string pSort { get; set; }
    }
}
