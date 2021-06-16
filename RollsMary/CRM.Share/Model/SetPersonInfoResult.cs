using System.ComponentModel;

namespace CRM.Share.Model {

    public class SetPersonInfoResult : INotifyPropertyChanged {

        [System.NonSerializedAttribute()]
        private System.Runtime.Serialization.ExtensionDataObject extensionDataField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private long RowIDField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private string wAddressField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private string wAgentCodeInField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private System.Nullable<System.DateTime> wBirthdateField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private string wCNameField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private long wCrtByField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private System.DateTime wCrtDtField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private string wENameField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private char wGenderField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private string wNationalityField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private string wNicknameField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private string wProvinceField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private System.Nullable<long> wRefRIDField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private string wRoleField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private string wSpeakLangCdField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private char wStatusField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private string wTelBusinessField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private string wTelHomeField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private string wTelOtherField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private long wUpdByField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private System.DateTime wUpdDtField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private string wWritenLangCdField;

        [global::System.ComponentModel.BrowsableAttribute(false)]
        public System.Runtime.Serialization.ExtensionDataObject ExtensionData {
            get {
                return this.extensionDataField;
            }
            set {
                this.extensionDataField = value;
            }
        }

        [System.Runtime.Serialization.DataMemberAttribute()]
        public long RowID {
            get {
                return this.RowIDField;
            }
            set {
                if ((this.RowIDField.Equals(value) != true)) {
                    this.RowIDField = value;
                    this.NotifyPropertyChanged("RowID");
                }
            }
        }

        [System.Runtime.Serialization.DataMemberAttribute()]
        public string wAddress {
            get {
                return this.wAddressField;
            }
            set {
                if ((object.ReferenceEquals(this.wAddressField, value) != true)) {
                    this.wAddressField = value;
                    this.NotifyPropertyChanged("wAddress");
                }
            }
        }

        [System.Runtime.Serialization.DataMemberAttribute()]
        public string wAgentCodeIn {
            get {
                return this.wAgentCodeInField;
            }
            set {
                if ((object.ReferenceEquals(this.wAgentCodeInField, value) != true)) {
                    this.wAgentCodeInField = value;
                    this.NotifyPropertyChanged("wAgentCodeIn");
                }
            }
        }

        [System.Runtime.Serialization.DataMemberAttribute()]
        public System.Nullable<System.DateTime> wBirthdate {
            get {
                return this.wBirthdateField;
            }
            set {
                if ((this.wBirthdateField.Equals(value) != true)) {
                    this.wBirthdateField = value;
                    this.NotifyPropertyChanged("wBirthdate");
                }
            }
        }

        [System.Runtime.Serialization.DataMemberAttribute()]
        public string wCName {
            get {
                return this.wCNameField;
            }
            set {
                if ((object.ReferenceEquals(this.wCNameField, value) != true)) {
                    this.wCNameField = value;
                    this.NotifyPropertyChanged("wCName");
                }
            }
        }

        [System.Runtime.Serialization.DataMemberAttribute()]
        public long wCrtBy {
            get {
                return this.wCrtByField;
            }
            set {
                if ((this.wCrtByField.Equals(value) != true)) {
                    this.wCrtByField = value;
                    this.NotifyPropertyChanged("wCrtBy");
                }
            }
        }

        [System.Runtime.Serialization.DataMemberAttribute()]
        public System.DateTime wCrtDt {
            get {
                return this.wCrtDtField;
            }
            set {
                if ((this.wCrtDtField.Equals(value) != true)) {
                    this.wCrtDtField = value;
                    this.NotifyPropertyChanged("wCrtDt");
                }
            }
        }

        [System.Runtime.Serialization.DataMemberAttribute()]
        public string wEName {
            get {
                return this.wENameField;
            }
            set {
                if ((object.ReferenceEquals(this.wENameField, value) != true)) {
                    this.wENameField = value;
                    this.NotifyPropertyChanged("wEName");
                }
            }
        }

        [System.Runtime.Serialization.DataMemberAttribute()]
        public char wGender {
            get {
                return this.wGenderField;
            }
            set {
                if ((this.wGenderField.Equals(value) != true)) {
                    this.wGenderField = value;
                    this.NotifyPropertyChanged("wGender");
                }
            }
        }

        [System.Runtime.Serialization.DataMemberAttribute()]
        public string wNationality {
            get {
                return this.wNationalityField;
            }
            set {
                if ((object.ReferenceEquals(this.wNationalityField, value) != true)) {
                    this.wNationalityField = value;
                    this.NotifyPropertyChanged("wNationality");
                }
            }
        }

        [System.Runtime.Serialization.DataMemberAttribute()]
        public string wNickname {
            get {
                return this.wNicknameField;
            }
            set {
                if ((object.ReferenceEquals(this.wNicknameField, value) != true)) {
                    this.wNicknameField = value;
                    this.NotifyPropertyChanged("wNickname");
                }
            }
        }

        [System.Runtime.Serialization.DataMemberAttribute()]
        public string wProvince {
            get {
                return this.wProvinceField;
            }
            set {
                if ((object.ReferenceEquals(this.wProvinceField, value) != true)) {
                    this.wProvinceField = value;
                    this.NotifyPropertyChanged("wProvince");
                }
            }
        }

        [System.Runtime.Serialization.DataMemberAttribute()]
        public System.Nullable<long> wRefRID {
            get {
                return this.wRefRIDField;
            }
            set {
                if ((this.wRefRIDField.Equals(value) != true)) {
                    this.wRefRIDField = value;
                    this.NotifyPropertyChanged("wRefRID");
                }
            }
        }

        [System.Runtime.Serialization.DataMemberAttribute()]
        public string wRole {
            get {
                return this.wRoleField;
            }
            set {
                if ((object.ReferenceEquals(this.wRoleField, value) != true)) {
                    this.wRoleField = value;
                    this.NotifyPropertyChanged("wRole");
                }
            }
        }

        [System.Runtime.Serialization.DataMemberAttribute()]
        public string wSpeakLangCd {
            get {
                return this.wSpeakLangCdField;
            }
            set {
                if ((object.ReferenceEquals(this.wSpeakLangCdField, value) != true)) {
                    this.wSpeakLangCdField = value;
                    this.NotifyPropertyChanged("wSpeakLangCd");
                }
            }
        }

        [System.Runtime.Serialization.DataMemberAttribute()]
        public char wStatus {
            get {
                return this.wStatusField;
            }
            set {
                if ((this.wStatusField.Equals(value) != true)) {
                    this.wStatusField = value;
                    this.NotifyPropertyChanged("wStatus");
                }
            }
        }

        [System.Runtime.Serialization.DataMemberAttribute()]
        public string wTelBusiness {
            get {
                return this.wTelBusinessField;
            }
            set {
                if ((object.ReferenceEquals(this.wTelBusinessField, value) != true)) {
                    this.wTelBusinessField = value;
                    this.NotifyPropertyChanged("wTelBusiness");
                }
            }
        }

        [System.Runtime.Serialization.DataMemberAttribute()]
        public string wTelHome {
            get {
                return this.wTelHomeField;
            }
            set {
                if ((object.ReferenceEquals(this.wTelHomeField, value) != true)) {
                    this.wTelHomeField = value;
                    this.NotifyPropertyChanged("wTelHome");
                }
            }
        }

        [System.Runtime.Serialization.DataMemberAttribute()]
        public string wTelOther {
            get {
                return this.wTelOtherField;
            }
            set {
                if ((object.ReferenceEquals(this.wTelOtherField, value) != true)) {
                    this.wTelOtherField = value;
                    this.NotifyPropertyChanged("wTelOther");
                }
            }
        }

        [System.Runtime.Serialization.DataMemberAttribute()]
        public long wUpdBy {
            get {
                return this.wUpdByField;
            }
            set {
                if ((this.wUpdByField.Equals(value) != true)) {
                    this.wUpdByField = value;
                    this.NotifyPropertyChanged("wUpdBy");
                }
            }
        }

        [System.Runtime.Serialization.DataMemberAttribute()]
        public System.DateTime wUpdDt {
            get {
                return this.wUpdDtField;
            }
            set {
                if ((this.wUpdDtField.Equals(value) != true)) {
                    this.wUpdDtField = value;
                    this.NotifyPropertyChanged("wUpdDt");
                }
            }
        }

        [System.Runtime.Serialization.DataMemberAttribute()]
        public string wWritenLangCd {
            get {
                return this.wWritenLangCdField;
            }
            set {
                if ((object.ReferenceEquals(this.wWritenLangCdField, value) != true)) {
                    this.wWritenLangCdField = value;
                    this.NotifyPropertyChanged("wWritenLangCd");
                }
            }
        }

        public event PropertyChangedEventHandler PropertyChanged;

        private void NotifyPropertyChanged(string property) {
            if (PropertyChanged != null) {
                PropertyChanged(this, new PropertyChangedEventArgs(property));
            }
        }
    }
}