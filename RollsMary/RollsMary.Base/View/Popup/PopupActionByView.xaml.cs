namespace RollsMary.Base.View.Popup {

    /// <summary>
    /// Description for PopupActionBy.
    /// </summary>
    public partial class PopupActionByView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupActionBy class.
        /// </summary>
        public PopupActionByView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupActionBy(null);
            InitializeComponent();
            /* 僅為Dev操作時方便，經手人會從App.config自動讀取，有設置以下Key的會自動加上.  
               <add key="IsAutoInputActionForDev" value="true"/>
                <add key="AutoInputActionForDev" value="*****"/>
            */
           
        }

        public PopupActionByView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupActionBy(pKey);
            InitializeComponent();
        }

        private void BaseCore_Loaded(object sender, System.Windows.RoutedEventArgs e) {
            tbActionCode1st.Focus();
            if (Share.Global.SysInfo.IsAutoInputActionForDev) {
                try {
                    var _paramIn = ((ViewModel.Popup.PopupActionByViewModel)this.DataContext).ParamIn;
                    if (_paramIn != null && ((Model.ActionByModel)_paramIn).pCheckAuth == true) {
                        tbActionCode1st.Password = Share.Global.SysInfo.AutoInputActionAUTHForDev;
                    } else {
                        tbActionCode1st.Password = Share.Global.SysInfo.AutoInputActionForDev;
                    }
                } catch {
                    tbActionCode1st.Password = Share.Global.SysInfo.AutoInputActionForDev;
                }


            }
        }


    }
}