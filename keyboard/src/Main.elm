port module Main exposing (main)

import Browser
import Html exposing (Html, button, div, h1, h2, nav, p, text)
import Html.Attributes exposing (style)
import Html.Events exposing (onClick)
import Page1
import Page2
import Page3


port keyPressed : (String -> msg) -> Sub msg


port textPasted : (String -> msg) -> Sub msg


type Page
    = Page1Route
    | Page2Route
    | Page3Route


type alias Model =
    { currentPage : Page
    , page1 : Page1.Model
    , page2 : Page2.Model
    , page3 : Page3.Model
    , draft : String
    }


type Msg
    = GoTo Page
    | Page1Msg Page1.Msg
    | Page2Msg Page2.Msg
    | Page3Msg Page3.Msg
    | KeyPressed String
    | TextPasted String


main : Program () Model Msg
main =
    Browser.element
        { init = \_ -> ( init, Cmd.none )
        , update = update
        , view = view
        , subscriptions = subscriptions
        }


init : Model
init =
    { currentPage = Page1Route
    , page1 = Page1.init
    , page2 = Page2.init
    , page3 = Page3.init
    , draft = ""
    }


subscriptions : Model -> Sub Msg
subscriptions _ =
    Sub.batch
        [ keyPressed KeyPressed
        , textPasted TextPasted
        ]


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        GoTo page ->
            ( { model | currentPage = page }, Cmd.none )

        Page1Msg pageMsg ->
            ( { model | page1 = Page1.update pageMsg model.page1 }, Cmd.none )

        Page2Msg pageMsg ->
            ( { model | page2 = Page2.update pageMsg model.page2 }, Cmd.none )

        Page3Msg pageMsg ->
            ( { model | page3 = Page3.update pageMsg model.page3 }, Cmd.none )

        KeyPressed key ->
            case key of
                "__ENTER__" ->
                    if String.isEmpty model.draft then
                        ( model, Cmd.none )

                    else
                        ( dispatchTextEnteredToCurrentPage model.draft { model | draft = "" }
                        , Cmd.none
                        )

                "__BACKSPACE__" ->
                    ( { model | draft = dropLastCharacter model.draft }, Cmd.none )

                _ ->
                    ( { model | draft = model.draft ++ key }, Cmd.none )

        TextPasted pastedText ->
            if String.isEmpty pastedText then
                ( model, Cmd.none )

            else
                ( dispatchTextEnteredToCurrentPage pastedText model
                , Cmd.none
                )

dispatchTextEnteredToCurrentPage : String -> Model -> Model
dispatchTextEnteredToCurrentPage value model =
    case model.currentPage of
        Page1Route ->
            { model | page1 = Page1.update (Page1.TextEntered value) model.page1 }

        Page2Route ->
            { model | page2 = Page2.update (Page2.TextEntered value) model.page2 }

        Page3Route ->
            { model | page3 = Page3.update (Page3.TextEntered value) model.page3 }


dropLastCharacter : String -> String
dropLastCharacter value =
    value
        |> String.toList
        |> List.reverse
        |> List.drop 1
        |> List.reverse
        |> String.fromList


view : Model -> Html Msg
view model =
    div
        [ style "font-family" "sans-serif"
        , style "max-width" "44rem"
        , style "margin" "2rem auto"
        , style "padding" "0 1rem 2rem"
        ]
        [ h1 [] [ text "Simple Elm SPA" ]
        , p [] [ text "Type anywhere on the page. Typed text stays buffered until you press Enter. Pasted text is logged immediately on the active page." ]
        , viewKeyboardPanel model.draft
        , viewMenu model.currentPage
        , viewPage model
        ]


viewKeyboardPanel : String -> Html Msg
viewKeyboardPanel draft =
    div
        [ style "margin" "1rem 0 1.5rem"
        , style "padding" "1rem"
        , style "border" "1px dashed #999"
        , style "border-radius" "0.5rem"
        ]
        [ h2 [ style "margin-top" "0" ] [ text "Keyboard buffer" ]
        , p [] [ text ("Current typed text: " ++ showDraft draft) ]
        ]


showDraft : String -> String
showDraft draft =
    if String.isEmpty draft then
        "(empty)"

    else
        draft


viewMenu : Page -> Html Msg
viewMenu currentPage =
    nav
        [ style "display" "flex"
        , style "gap" "0.75rem"
        , style "margin" "1.5rem 0"
        ]
        [ viewMenuButton currentPage Page1Route "page1"
        , viewMenuButton currentPage Page2Route "page2"
        , viewMenuButton currentPage Page3Route "page3"
        ]


viewMenuButton : Page -> Page -> String -> Html Msg
viewMenuButton currentPage targetPage label =
    button
        [ onClick (GoTo targetPage)
        , style "padding" "0.5rem 0.75rem"
        , style "border" "1px solid #333"
        , style "background-color" <|
            if currentPage == targetPage then
                "#d9eaff"

            else
                "#fff"
        , style "cursor" "pointer"
        ]
        [ text label ]


viewPage : Model -> Html Msg
viewPage model =
    case model.currentPage of
        Page1Route ->
            Html.map Page1Msg (Page1.view model.page1)

        Page2Route ->
            Html.map Page2Msg (Page2.view model.page2)

        Page3Route ->
            Html.map Page3Msg (Page3.view model.page3)
