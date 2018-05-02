using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {

    [DataContract]
    public class SetUnitPriceAndCostByRowIdRt : BaseListRt {

        [DataMember]
        public Int64 pRowId { get; set; }

    }

}