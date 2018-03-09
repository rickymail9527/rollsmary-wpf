using System;
using System.Reflection;

namespace RollsMary.WebAPI.SunTrip.Areas.HelpPage.ModelDescriptions
{
    public interface IModelDocumentationProvider
    {
        string GetDocumentation(MemberInfo member);

        string GetDocumentation(Type type);
    }
}