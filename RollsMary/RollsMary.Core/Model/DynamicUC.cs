using System.Windows.Controls;

namespace RollsMary.Core.Model {
    /// <summary>
    /// This class is used to hold the dynamic type while creating user control from the assembly.
    /// </summary>
    public class DynamicUC {

        /// <summary>
        /// Key used to create the instance of the user control.
        /// </summary>
        public string Key { get; set; }

        /// <summary>
        /// This is going to use only when we open new window to create record.
        /// </summary>
        public UserControl LoadedView { get; set; }


    }
}
