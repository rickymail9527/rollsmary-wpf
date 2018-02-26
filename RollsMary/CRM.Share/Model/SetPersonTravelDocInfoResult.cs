using System.ComponentModel;

namespace CRM.Share.Model {

    public class SetPersonTravelDocInfoResult : INotifyPropertyChanged {

        [System.NonSerializedAttribute()]
        private System.Runtime.Serialization.ExtensionDataObject extensionDataField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private long RowIDField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private long wCrtByField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private System.DateTime wCrtDtField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private System.DateTime wExpiryDateField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private string wIDNoField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private string wIDTypeField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private string wIssueAtField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private long wPersonRIDField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private string wRemarkField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private char wStatusField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private long wUpdByField;

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private System.DateTime wUpdDtField;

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
        public System.DateTime wExpiryDate {
            get {
                return this.wExpiryDateField;
            }
            set {
                if ((this.wExpiryDateField.Equals(value) != true)) {
                    this.wExpiryDateField = value;
                    this.NotifyPropertyChanged("wExpiryDate");
                }
            }
        }

        [System.Runtime.Serialization.DataMemberAttribute()]
        public string wIDNo {
            get {
                return this.wIDNoField;
            }
            set {
                if ((object.ReferenceEquals(this.wIDNoField, value) != true)) {
                    this.wIDNoField = value;
                    this.NotifyPropertyChanged("wIDNo");
                }
            }
        }

        [System.Runtime.Serialization.DataMemberAttribute()]
        public string wIDType {
            get {
                return this.wIDTypeField;
            }
            set {
                if ((object.ReferenceEquals(this.wIDTypeField, value) != true)) {
                    this.wIDTypeField = value;
                    this.NotifyPropertyChanged("wIDType");
                }
            }
        }

        [System.Runtime.Serialization.DataMemberAttribute()]
        public string wIssueAt {
            get {
                return this.wIssueAtField;
            }
            set {
                if ((object.ReferenceEquals(this.wIssueAtField, value) != true)) {
                    this.wIssueAtField = value;
                    this.NotifyPropertyChanged("wIssueAt");
                }
            }
        }

        [System.Runtime.Serialization.DataMemberAttribute()]
        public long wPersonRID {
            get {
                return this.wPersonRIDField;
            }
            set {
                if ((this.wPersonRIDField.Equals(value) != true)) {
                    this.wPersonRIDField = value;
                    this.NotifyPropertyChanged("wPersonRID");
                }
            }
        }

        [System.Runtime.Serialization.DataMemberAttribute()]
        public string wRemark {
            get {
                return this.wRemarkField;
            }
            set {
                if ((object.ReferenceEquals(this.wRemarkField, value) != true)) {
                    this.wRemarkField = value;
                    this.NotifyPropertyChanged("wRemark");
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

        public event PropertyChangedEventHandler PropertyChanged;

        private void NotifyPropertyChanged(string property) {
            if (PropertyChanged != null) {
                PropertyChanged(this, new PropertyChangedEventArgs(property));
            }
        }
    }
}