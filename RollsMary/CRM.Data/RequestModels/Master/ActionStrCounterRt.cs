using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class ActionStrCounterRt : BaseRt {
        [DataMember]
        public ActionStrCounterResult pResult { get; set; }       
    }
}