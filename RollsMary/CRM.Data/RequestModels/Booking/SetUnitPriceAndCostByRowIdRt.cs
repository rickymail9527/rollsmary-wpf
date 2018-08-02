using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {

    [DataContract]
    public class SetUnitPriceAndCostByRowIdRt : BaseRt {

        [DataMember]
        public long pRowId { get; set; }

    }

}