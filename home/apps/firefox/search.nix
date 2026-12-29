_: {
  programs.firefox = {
    policies = {
      SearchBar = "unified";
      SearchEngines = {
        Remove = [
          "百度"
          "Perplexity"
        ];
      };
      SearchSuggestEnabled = true;
    };

    profiles.renna.search = {
      force = true;
      default = "google";
      privateDefault = "google";

      engines = {
        bing.metaData.hidden = true;
        google.metaData.alias = "@g"; # builtin engines only support specifying one additional alias
      };
    };
  };
}
