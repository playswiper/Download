package com.playswiper.mobile;

import android.app.Activity;
import android.os.Bundle;
import android.view.View;
import android.view.WindowManager;
import android.webkit.*;
import android.widget.*;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.view.Gravity;

public class MainActivity extends Activity {
 private WebView webView;
 private boolean offlineLoaded=false, fullscreen=false;
 private class NativeControls {
  @JavascriptInterface public void exitApp(){runOnUiThread(()->finish());}
  @JavascriptInterface public void setFullscreen(boolean enabled){runOnUiThread(()->applyFullscreen(enabled));}
  @JavascriptInterface public void openOnline(){runOnUiThread(()->{offlineLoaded=false;webView.loadUrl("https://playswiper.com/?android=1");});}
 }
 @Override public void onCreate(Bundle state){
  super.onCreate(state);
  getWindow().setStatusBarColor(Color.rgb(5,8,13));getWindow().setNavigationBarColor(Color.rgb(5,8,13));
  FrameLayout root=new FrameLayout(this);
  webView=new WebView(this);webView.setBackgroundColor(Color.rgb(7,9,13));
  WebSettings settings=webView.getSettings();settings.setJavaScriptEnabled(true);settings.setDomStorageEnabled(true);settings.setMediaPlaybackRequiresUserGesture(false);
  webView.addJavascriptInterface(new NativeControls(),"SwiperNative");webView.setWebChromeClient(new WebChromeClient());
  webView.setWebViewClient(new WebViewClient(){
   @Override public void onPageFinished(WebView view,String url){
    view.evaluateJavascript("window.swiperDesktop={openOnline:()=>SwiperNative.openOnline(),exit:()=>SwiperNative.exitApp(),toggleFullscreen:()=>SwiperNative.setFullscreen(true)};",null);
   }
   @Override public boolean shouldOverrideUrlLoading(WebView view,WebResourceRequest request){
    String host=request.getUrl().getHost();if(host==null)return false;
    return !(host.equals("playswiper.com")||host.equals("www.playswiper.com")||host.endsWith(".playswiper.com")||host.endsWith(".supabase.co")||host.equals("accounts.google.com")||host.equals("appleid.apple.com")||host.equals("github.com"));
   }
   @Override public void onReceivedError(WebView view,WebResourceRequest request,WebResourceError error){
    if(request.isForMainFrame()&&!offlineLoaded){offlineLoaded=true;view.loadUrl("file:///android_asset/offline.html");}
   }
  });
  root.addView(webView,new FrameLayout.LayoutParams(-1,-1));
  LinearLayout dock=new LinearLayout(this);dock.setOrientation(LinearLayout.HORIZONTAL);dock.setGravity(Gravity.CENTER);dock.setPadding(dp(8),dp(7),dp(8),dp(7));
  GradientDrawable dockBg=new GradientDrawable();dockBg.setColor(Color.argb(240,3,6,11));dockBg.setCornerRadius(dp(16));dockBg.setStroke(dp(1),Color.rgb(48,64,84));dock.setBackground(dockBg);
  Button full=makeButton("Full screen",false);full.setOnClickListener(v->applyFullscreen(!fullscreen));
  Button exit=makeButton("Exit",true);exit.setOnClickListener(v->finish());
  dock.addView(full,new LinearLayout.LayoutParams(-2,-2));LinearLayout.LayoutParams ep=new LinearLayout.LayoutParams(-2,-2);ep.leftMargin=dp(8);dock.addView(exit,ep);
  FrameLayout.LayoutParams dockParams=new FrameLayout.LayoutParams(-2,-2,Gravity.BOTTOM|Gravity.CENTER_HORIZONTAL);dockParams.bottomMargin=dp(10);root.addView(dock,dockParams);
  setContentView(root);webView.loadUrl("https://playswiper.com/?android=1");
 }
 private Button makeButton(String text,boolean danger){
  Button b=new Button(this);b.setText(text);b.setTextAllCaps(false);b.setTextSize(13);b.setTypeface(Typeface.DEFAULT,Typeface.BOLD);b.setTextColor(danger?Color.rgb(255,220,225):Color.rgb(237,245,255));
  GradientDrawable bg=new GradientDrawable();bg.setColor(danger?Color.rgb(37,26,30):Color.rgb(21,31,44));bg.setCornerRadius(dp(11));bg.setStroke(dp(1),danger?Color.rgb(84,51,59):Color.rgb(51,68,90));b.setBackground(bg);return b;
 }
 private void applyFullscreen(boolean enabled){
  fullscreen=enabled;
  if(enabled){getWindow().addFlags(WindowManager.LayoutParams.FLAG_FULLSCREEN);getWindow().getDecorView().setSystemUiVisibility(View.SYSTEM_UI_FLAG_FULLSCREEN|View.SYSTEM_UI_FLAG_HIDE_NAVIGATION|View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY|View.SYSTEM_UI_FLAG_LAYOUT_STABLE|View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION|View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN);}
  else{getWindow().clearFlags(WindowManager.LayoutParams.FLAG_FULLSCREEN);getWindow().getDecorView().setSystemUiVisibility(View.SYSTEM_UI_FLAG_LAYOUT_STABLE);}
 }
 private int dp(int value){return (int)(value*getResources().getDisplayMetrics().density+0.5f);}
 @Override public void onBackPressed(){if(webView!=null&&webView.canGoBack())webView.goBack();else super.onBackPressed();}
}