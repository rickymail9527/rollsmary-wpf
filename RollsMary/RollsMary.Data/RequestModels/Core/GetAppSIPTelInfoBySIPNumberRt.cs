using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {

    [DataContract]
    public class GetAppSIPTelInfoBySIPNumberRt : BaseRt {
        [DataMember]
        public string pSIPNumber { get; set; }
    }
}
