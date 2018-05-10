using System.Runtime.Serialization;
using System.Windows;

namespace RollsMary.Data.DataContext.MarketingContext
{
    public partial class GetReturnMCommSetResult {
        private string _RecordState = "N";

        [DataMember]
        public string RecordState
        {
            get { return _RecordState ?? "N"; }
            set { _RecordState = value; }
        }

        private Visibility __DeleteVisibility = Visibility.Hidden;
        public Visibility DeleteVisibility
        {
            get { return __DeleteVisibility; }
            set
            {
                __DeleteVisibility = value;
               // RaisePropertyChanged("DeleteVisibility");
            }
        }

    }
}
