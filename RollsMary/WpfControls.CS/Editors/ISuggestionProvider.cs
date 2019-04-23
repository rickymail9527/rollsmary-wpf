

namespace WpfControls.Editors
{
    using System.Collections;

    public interface ISuggestionProvider
    {

        #region Public Methods

        IEnumerable GetSuggestions(string filter, string paramIn);

        #endregion Public Methods

    }
}
