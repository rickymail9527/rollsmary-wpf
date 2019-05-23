using RollsMary.Data.DataContext.MasterContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {
    [DataContract]
    public class SetQueProcsRt : BaseRt {
        [DataMember]
        public int wCompNo { get; set; }

        [DataMember]
        public string wProcsType { get; set; }

        [DataMember]
        public string wSpName { get; set; }

        [DataMember]
        public string wSpParam { get; set; }

        [DataMember]
        public long wUpdBy { get; set; }
    }
}
