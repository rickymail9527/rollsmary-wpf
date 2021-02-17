using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GenStaffCardActCodeRt : BaseRt {

        [DataMember]
        public string wSt15de { get; set; }
    }
}