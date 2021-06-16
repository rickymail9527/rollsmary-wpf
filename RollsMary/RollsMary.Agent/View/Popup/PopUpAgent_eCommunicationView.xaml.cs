using System;
using RollsMary.Base.View;

namespace RollsMary.Agent.View.Popup
{
    /// <summary>
    /// Interaction logic for PopUpAgent_eCommunicationView.xaml
    /// </summary>
    public partial class PopUpAgent_eCommunicationView : BaseCore
    {
        public PopUpAgent_eCommunicationView()
        {
            this.DataContext = Agent.ViewModel.ViewModelLocator.PopUpAgent_eCommunicationView(null);
            InitializeComponent();
        }

        public PopUpAgent_eCommunicationView(string pKey = null)
       {
            this.DataContext = Agent.ViewModel.ViewModelLocator.PopUpAgent_eCommunicationView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel()
        {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopUpAgent_eCommunicationView(null);
        }
    }
}
