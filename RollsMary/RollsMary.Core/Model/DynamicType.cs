using System;
using System.Reflection;
using System.Windows.Controls;

namespace RollsMary.Core.Model {
    /// <summary>
    /// This class is used to hold the dynamic type while creating user control from the assembly.
    /// </summary>
    public class DynamicType {
        /// <summary>
        /// This physical path of the dll
        /// </summary>
        public string Path { get; set; }

        /// <summary>
        /// Key used to create the instance of the user control.
        /// </summary>
        public string Key { get; set; }

        /// <summary>
        /// The type loaded from the physical path.
        /// This is going to use for both, menu navigation and Add new record.
        /// </summary>
        public Type LoadedType { get; set; }

        /// <summary>
        /// This used to store the assembly loaded from the Physical location.
        /// </summary>
        public Assembly CustomAssembly { get; set; }

        /// <summary>
        /// This used to identify the namespace which we need to load from the Assembly.
        /// </summary>
        public string Namespace { get; set; }

        /// <summary>
        /// The user control object created from the LoadedType.
        /// </summary>
        public UserControl UC { get; set; }

        public bool InUse { get; set; }
    }
}
