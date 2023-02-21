using RollsMary.Data.DataContext.BPlayDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.BPlay {

    [DataContract]
    public class SetBPlaySetRt : BaseRt {

        [DataMember]
        public List<GetBPlaySetResult> pLst { get; set; }
    }
}