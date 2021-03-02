namespace RollsMary.Base.View.UserControls {
    public partial class UcColorIndicatorView : BaseCore {

        public UcColorIndicatorView() {
            InitializeComponent();
        }

        //public List<Option> ColorDataList {
        //    get {
        //        MessageBox.Show("Value get");
        //        return (List<Option>)GetValue(ColorDataListProperty);
        //    }
        //    set {
        //        MessageBox.Show("Value set");
        //        SetValue(ColorDataListProperty, value);
        //        icColorList.DataContext = value;
        //    }
        //}

        //public static readonly DependencyProperty ColorDataListProperty =
        //    DependencyProperty.Register("ColorDataList", typeof(List<Option>),
        //                                   typeof(UcColorIndicatorView),
        //    //new FrameworkPropertyMetadata(new PropertyChangedCallback(IsValuePassed_Changed)
        //    new FrameworkPropertyMetadata(default(string), FrameworkPropertyMetadataOptions.BindsTwoWayByDefault));

        //public static void IsValuePassed_Changed(DependencyObject obj, DependencyPropertyChangedEventArgs e) {
        //    MessageBox.Show("Value passed");
        //}
    }
}