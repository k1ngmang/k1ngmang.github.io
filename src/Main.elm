port module Main exposing (main)

import Browser
import Content exposing (Inline(..), Paragraph, bio)
import Html exposing (Html, a, button, div, h1, h2, h3, img, li, p, text, ul)
import Html.Attributes exposing (alt, class, href, id, rel, src, style, target)
import Html.Events exposing (onClick)


port setDarkTheme : Bool -> Cmd msg


type Msg
    = ToggleTheme


main : Program Bool Bool Msg
main =
    Browser.document
        { init = \dark -> ( dark, Cmd.none )
        , update = \ToggleTheme dark -> ( not dark, setDarkTheme (not dark) )
        , subscriptions = \_ -> Sub.none
        , view = \dark -> { title = bio.title, body = [ viewPage dark ] }
        }


viewPage : Bool -> Html Msg
viewPage dark =
    div
        [ style "min-height" "100vh"
        , style "font-family" "'IBM Plex Sans', system-ui, sans-serif"
        , style "line-height" "1.6"
        , style "padding" "48px 20px 80px"
        ]
        [ div
            [ style "max-width" "760px"
            , style "margin" "0 auto"
            ]
            [ headerBlock dark
            , introBlock
            , sectionBlock "history" "История" (List.map viewChapter bio.chapters)
            , sectionBlock "projects" "Проекты" [ viewProjects bio.projects ]
            , footerBlock
            ]
        ]


headerBlock : Bool -> Html Msg
headerBlock dark =
    div
        [ class "profile"
        , style "padding-bottom" "32px"
        , style "margin-bottom" "36px"
        , style "border-bottom" "1px solid var(--line)"
        ]
        [ h1
            [ style "margin" "0 0 14px"
            , style "font-size" "clamp(2.6rem, 7vw, 4.6rem)"
            , style "font-weight" "600"
            , style "letter-spacing" "-0.04em"
            ]
            [ text bio.title ]
        , img [ src "portrait-lines.webp", alt "Контурный портрет k1ngmang" ] []
        , div [ style "display" "flex", style "gap" "20px", style "flex-wrap" "wrap" ]
            (List.map (\contact -> contactLink contact.label contact.url) bio.contacts)
        , div [ class "profile-actions" ]
            [ a [ href "#projects", class "bracket-link" ] [ text "[ Проекты ]" ]
            , button [ class "bracket-link", onClick ToggleTheme ]
                [ text
                    (if dark then
                        "[ Светлая тема ]"

                     else
                        "[ Тёмная тема ]"
                    )
                ]
            ]
        ]


introBlock : Html Msg
introBlock =
    div
        [ style "font-size" "1.15rem"
        , style "line-height" "1.7"
        , style "max-width" "62ch"
        , style "margin-bottom" "56px"
        ]
        (List.map viewParagraph bio.intro)


sectionBlock : String -> String -> List (Html Msg) -> Html Msg
sectionBlock sectionId title content =
    div [ id sectionId, style "margin-bottom" "56px" ]
        [ h2
            [ style "margin" "0 0 24px"
            , style "font-size" "0.9rem"
            , style "font-weight" "700"
            , style "text-transform" "uppercase"
            , style "letter-spacing" "0.12em"
            , style "color" "var(--muted)"
            ]
            [ text title ]
        , div [] content
        ]


viewChapter : Content.Chapter -> Html Msg
viewChapter chapter =
    div
        [ class "chapter"
        , style "gap" "10px 28px"
        , style "margin-bottom" "36px"
        ]
        [ div
            [ style "font-size" "0.9rem"
            , style "font-weight" "600"
            , style "color" "var(--muted)"
            , style "padding-top" "4px"
            ]
            [ text chapter.period ]
        , div [ style "max-width" "62ch" ]
            [ h3
                [ style "margin" "0 0 10px"
                , style "font-size" "1.3rem"
                , style "font-weight" "600"
                , style "letter-spacing" "-0.02em"
                ]
                [ text chapter.title ]
            , div [] (List.map viewParagraph chapter.body)
            ]
        ]


viewParagraph : Paragraph -> Html Msg
viewParagraph paragraph =
    p [ style "margin" "0 0 10px" ] (List.map viewInline paragraph)


viewProjects : List Content.Project -> Html Msg
viewProjects projects =
    ul [ style "margin" "0", style "padding-left" "1.25em" ]
        (List.map viewProject projects)


viewProject : Content.Project -> Html Msg
viewProject project =
    li [ style "margin-bottom" "14px" ]
        [ a
            [ href project.url
            , target "_blank"
            , rel "noreferrer"
            , class "bracket-link"
            ]
            [ text ("[ " ++ project.title ++ " ]") ]
        , text (" — " ++ project.description)
        ]


viewInline : Content.Inline -> Html Msg
viewInline inline =
    case inline of
        Plain body ->
            text body

        Link label url_ ->
            a
                [ href url_
                , target "_blank"
                , rel "noreferrer"
                , style "color" "var(--link)"
                , style "text-decoration" "underline"
                ]
                [ text label ]


footerBlock : Html Msg
footerBlock =
    div
        [ style "margin-top" "64px"
        , style "padding-top" "28px"
        , style "border-top" "1px solid var(--line)"
        , style "display" "flex"
        , style "flex-wrap" "wrap"
        , style "gap" "20px"
        , style "justify-content" "space-between"
        , style "align-items" "center"
        ]
        [ div [ style "font-size" "0.95rem", style "color" "var(--muted)" ]
            [ text "ссылки ->" ]
        , div [ style "display" "flex", style "gap" "20px", style "flex-wrap" "wrap" ]
            (List.map (\contact -> contactLink contact.label contact.url) bio.contacts)
        ]


contactLink : String -> String -> Html Msg
contactLink label url_ =
    a
        [ href url_
        , target "_blank"
        , rel "noreferrer"
        , style "color" "inherit"
        , style "text-decoration" "none"
        , style "border-bottom" "1px solid currentColor"
        , style "padding-bottom" "2px"
        ]
        [ text label ]
