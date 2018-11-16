using System.ComponentModel;

namespace RollsMary.Agent.Model {
    public class OptionItem : INotifyPropertyChanged
    {   
        private string _wKey;
        public string wKey
        {
            get { return _wKey; }
            set
            {
                _wKey = value;
                OnPropertyChanged("wKey");
            }
        }

        private string _wTitle;
        public string wTitle
        {
            get { return _wTitle; }
            set
            {
                _wTitle = value;
                OnPropertyChanged("wTitle");
            }
        }

        private bool _wIsSelected;
        public bool wIsSelected
        {
            get { return _wIsSelected; }
            set
            {
                _wIsSelected = value;
                OnPropertyChanged("wIsSelected");
            }
        }

        public event PropertyChangedEventHandler PropertyChanged;

        private void OnPropertyChanged(string propertyName)
        {
            PropertyChangedEventHandler changed = PropertyChanged;
            if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
        }

    }
}
