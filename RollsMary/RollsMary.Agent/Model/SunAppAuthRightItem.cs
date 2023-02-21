using Newtonsoft.Json;
using System.ComponentModel;

namespace RollsMary.Agent.Model {
    public class SunAppAuthRightItem : INotifyPropertyChanged {
        private string __Title;
        [JsonProperty(PropertyName = "display_name")]
        public string Title {
            get { return __Title; }
            set {
                __Title = value;
                this.OnPropertyChange("Title");
            }
        }

        private bool __IsSelected;
        [JsonProperty(PropertyName = "has_permission")]
        public bool IsSelected {
            get { return __IsSelected; }
            set {
                __IsSelected = value;
                this.OnPropertyChange("IsSelected");
            }
        }


        private string __code;
        [JsonProperty(PropertyName = "name")]
        public string Code {
            get { return __code; }
            set {
                __code = value;
            }
        }


        public event PropertyChangedEventHandler PropertyChanged;
        private void OnPropertyChange(string propertyname) {
            if (PropertyChanged != null) {
                PropertyChanged(this, new PropertyChangedEventArgs(propertyname));
            }
        }
    }


}
