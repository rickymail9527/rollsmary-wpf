using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;
using RollsMary.Share.Models;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class GetBlackListInfoByMatchKeyV2Rt : BaseListRt {
        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public List<BlackListCheckModel> pCheckLst { get; set; }

    }
}
