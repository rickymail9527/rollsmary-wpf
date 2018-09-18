using System.ComponentModel;

namespace CRM.Share.Model {

    public class GridStatusHandler : INotifyPropertyChanged {

        /// <summary>
        /// Grid Add button visibility
        /// </summary>
        private bool _addVisibility;

        public bool AddVisibility {
            get {
                return this._addVisibility;
            }
            set {
                if ((object.ReferenceEquals(this._addVisibility, value) != true)) {
                    this._addVisibility = value;
                    this.NotifyPropertyChanged("AddVisibility");
                }
            }
        }

        /// <summary>
        /// Grid Edit button visibility
        /// </summary>
        private bool _editVisibility;

        public bool EditVisibility {
            get {
                return this._editVisibility;
            }
            set {
                if ((object.ReferenceEquals(this._editVisibility, value) != true)) {
                    this._editVisibility = value;
                    this.NotifyPropertyChanged("EditVisibility");
                }
            }
        }

        /// <summary>
        /// Grid Delete button visibility
        /// </summary>
        private bool _deleteVisibility;

        public bool DeleteVisibility {
            get {
                return this._deleteVisibility;
            }
            set {
                if ((object.ReferenceEquals(this._deleteVisibility, value) != true)) {
                    this._deleteVisibility = value;
                    this.NotifyPropertyChanged("DeleteVisibility");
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