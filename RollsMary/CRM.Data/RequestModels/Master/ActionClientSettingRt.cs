using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class ActionClientSettingRt : BaseRt {
        [DataMember]
        public ActionClientSettingResult pResult { get; set; }       
    }
}