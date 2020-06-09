using CRM.Data.DataContext.MasterDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetHotelRt : BaseRt {
        [DataMember]
        public List<SetHotelResult> pLst { get; set; }
    }
}