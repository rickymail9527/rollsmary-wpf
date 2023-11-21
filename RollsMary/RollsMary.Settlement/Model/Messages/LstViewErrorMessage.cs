using System.ComponentModel;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using System.Collections.ObjectModel;
using RollsMary.Share.Models;

namespace RollsMary.Settlement.Model.Messages {
    public class LstViewErrorMessage : ModelBase {
        public ObservableCollection<ErrorMessageLstViewResult> ErrorMessageResult; 
    }
}
