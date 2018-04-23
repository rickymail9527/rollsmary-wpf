using System;
using System.Runtime.Serialization;

namespace RollsMary.Share.Models.Operate {
    /// <summary>
    /// 識別出的客人信息
    /// 與PersonIdentity對應
    /// wFaceGroupGuid = PersonIdentity.person_guid 
    /// wRefNo = PersonIdentity.name
    /// </summary>
    [DataContract]
    public class OpIdentifyFaceCustModel : System.ComponentModel.INotifyPropertyChanged {
        /// <summary>
        /// wFaceGroupGuid = PersonIdentity.person_guid  
        /// </summary>
        [DataMember]
        public Guid? wFaceGroupGuid { get; set; }
        /// <summary>
        ///wRefNo = PersonIdentity.name
        /// </summary>
        [DataMember]
        public string wRefNo { get; set; }

        /// <summary>
        /// 客人RID
        /// </summary>
        [DataMember]
        public long wCustomerRID { get; set; }

        [DataMember]
        public string wCustCName { get; set; }

        [DataMember]
        public string wCustNickName { get; set; }
        /// <summary>
        /// 對應eOperateTran.RowID，可以根據此RowID，
        /// 從eDocument找出圖片
        /// </summary>
        [DataMember]
        public long wOperateTranRID { get; set; }

        [DataMember]
        public string wAgentCodeIn { get; set; }

        [DataMember]
        public string wAgentCode { get; set; }

        [DataMember]
        public string wAgentCode_Display { get; set; }
        [DataMember]
        public string wAgentCName { get; set; }

        [DataMember]
        public char? wIsBlackList { get; set; }
        [DataMember]
        public string wBlackListRemark { get; set; }

        private bool _wIsSelected = true;
        public bool wIsSelected {
            get { return _wIsSelected; }
            set {
                _wIsSelected = value;
                RaisePropertyChanged("wIsSelected");
            }
        }

        public event System.ComponentModel.PropertyChangedEventHandler PropertyChanged;
        protected void RaisePropertyChanged(string propertyName) {
            System.ComponentModel.PropertyChangedEventHandler propertyChanged = this.PropertyChanged;
            if ((propertyChanged != null)) {
                propertyChanged(this, new System.ComponentModel.PropertyChangedEventArgs(propertyName));
            }
        }

    }
}
