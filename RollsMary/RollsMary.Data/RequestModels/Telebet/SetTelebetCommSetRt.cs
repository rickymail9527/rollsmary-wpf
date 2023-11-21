using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.SUNERP.TelebetContext;
using RollsMary.Share.Models;

namespace RollsMary.Data.RequestModels.Telebet {

    [DataContract]
    public class SetTelebetCommSetRt : BaseRt {

        [DataMember]
        public List<GetTelebetCommSetResult> pLst { get; set; }
    }
}
