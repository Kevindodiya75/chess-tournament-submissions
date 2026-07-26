<div class="anchor">
    <nav class="navBar">
        <a href="/">Home</a>
        <a href="/Participants" >Participants</a>
        <a href="/Tournament"> Tournaments</a>
        <a href="/Result"> Result</a>
    </nav>
</div>

<style>
    .anchor{
        width: 100%;
        background: #1f2937;
        box-shadow: 0 2px 10px rgba(0, 0, 0, 0.15);
    }
    .navBar{
        max-width: 1200px;
        margin: 0 auto;
        padding: 14px 24px;
        display: flex;
        justify-content: center;
        align-items: center;
        gap: 2rem;
    }
    .navBar a{
        text-decoration: none;
        color: #ffffff;
        font-size: 1rem;
        font-weight: 600;
        padding: 8px 16px;
        border-radius: 8px;
        transition: all 0.3s ease;
    }
    .navBar a:hover{
        background-color: rgb(77, 77, 245);
        color: white;
        transform: translateY(-2px);
    }
    .navBar a:active{
        transform: translateY(0);
    }
    
    @media (max-width: 600px) {
        .navBar {
            flex-direction: column;
            gap: 1rem;
            padding: 16px;
        }

        .navBar a {
            width: 100%;
            text-align: center;
        }
    }
</style>