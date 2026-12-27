// Keep the default deterministic for examples, tests and users who have
// not selected a language yet. Only explicit interface strings use tr().
// Filenames, layer names, text objects and codec identifiers bypass it.
buffer uiLanguage[1];

unverified proc english() uses [uiLanguage] {
    [uiLanguage] return uiLanguage[0]==1;
}

unverified proc tr(zh,en) uses [english] {
    [english,en,zh] return english() ? en : zh;
}
