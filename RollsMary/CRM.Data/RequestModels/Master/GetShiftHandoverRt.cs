using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {

    [DataContract]
  public class GetShiftHandoverRt: BaseListRt {      

         [DataMember]
         public char pwStatus { get; set; }

        [DataMember]
        public string pwLangCd { get; set; }
    }
  }
