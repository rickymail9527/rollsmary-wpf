using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;
using RollsMary.Share.Models;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class GetRecentPitTranDataRt : BaseRt {
        [DataMember]
        public List<RecentPitTranDataModel> pCustomerRidList { get; set; }
    }
}
