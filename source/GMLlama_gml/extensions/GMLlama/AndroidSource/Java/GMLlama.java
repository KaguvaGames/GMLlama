package ${YYAndroidPackageName};

import com.gamemaker.llama.GMLlamaEngine;

// The llama_* functions are C++ (GMLlamaInternal calls them). This class only gives the C++ side the app's included
// files and its folder.
public final class GMLlama extends GMLlamaInternal {
    public GMLlama() {
        GMLlamaEngine.attach(RunnerActivity.CurrentActivity);
    }
}
