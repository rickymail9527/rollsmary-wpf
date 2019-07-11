using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Share.Models {
    [DataContract]
    public class OpCustBlackListModel {
        [DataMember]
        public List<OpCustBlackModel> wCustLst { get; set; }
        [DataMember]
        public List<OpCustPhotoModel> wPhotoLst { get; set; }
    }
}
